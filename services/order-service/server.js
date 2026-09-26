import express from "express";
import mongoose from "mongoose";
import { Kafka } from "kafkajs";
import "dotenv/config";
import * as dns from 'node:dns';
import cors from "cors";
import { generateAuthToken } from 'aws-msk-iam-sasl-signer-js';

dns.setServers(["127.0.0.11", "1.1.1.1"]);

const app = express();

app.use(cors());
app.use(express.json());

// Database Connection
await mongoose.connect(process.env.DATABASE_URI);
console.log("MongoDB Connected");

// Kafka Connection
const kafka = new Kafka({
  clientId: "order-service",
  brokers: process.env.KAFKA_BROKERS.split(','),
  ssl: true,
  sasl: {
    mechanism: 'oauthbearer',
    oauthBearerProvider: async () => {
      const authTokenResponse = await generateAuthToken({
        region: 'ap-southeast-1',
      });
      return {
        value: authTokenResponse.token,
      };
    },
  },
});

const producer = kafka.producer();
await producer.connect();
console.log("Kafka Producer Connected");

const consumer = kafka.consumer({ groupId: "order-group" });
await consumer.connect();
console.log("Kafka Consumer Connected");

// Order Model
const Order = mongoose.model(
  "Order",
  new mongoose.Schema({
    productId: String,
    quantity: Number,
    status: {
      type: String,
      default: "PENDING",
    },
    rejectReason: String,
  })
);

// Health
app.get("/api/health", (req, res) => {
  res.json({
    service: "order-service",
    status: "UP",
  });
});

// Create Order
app.post("/api/orders", async (req, res) => {
  try {
    const order = await Order.create({
      productId: req.body.productId,
      quantity: req.body.quantity,
    });

    await producer.send({
      topic: "orders.created",
      messages: [
        {
          value: JSON.stringify({
            orderId: order._id.toString(),
            productId: order.productId,
            quantity: order.quantity,
          }),
        },
      ],
    });

    console.log("Event published:", order._id.toString());

    res.status(201).json(order);
  } catch (err) {
    console.error(err);
    res.status(500).json({
      message: err.message,
    });
  }
});

// Get All Orders
app.get("/api/orders", async (req, res) => {
  const orders = await Order.find();
  res.json(orders);
});

// Get Order 
app.get("/api/orders/:id", async (req, res) => {
  const order = await Order.findById(req.params.id);

  if (!order) {
    return res.status(404).json({
      message: "Order not found",
    });
  }

  res.json(order);
});

// Delete
app.delete("/api/orders/:id", async (req, res) => {
  await Order.findByIdAndDelete(req.params.id);

  res.json({
    message: "Deleted",
  });
});

// Lắng nghe kết quả xử lý từ inventory-service để đóng vòng saga
await consumer.subscribe({ topic: "orders.confirmed", fromBeginning: false });
await consumer.subscribe({ topic: "orders.rejected", fromBeginning: false });

await consumer.run({
  eachMessage: async ({ topic, message }) => {
    const event = JSON.parse(message.value.toString());

    if (topic === "orders.confirmed") {
      await Order.findByIdAndUpdate(event.orderId, { status: "CONFIRMED" });
      console.log(`Order ${event.orderId} -> CONFIRMED`);
    }

    if (topic === "orders.rejected") {
      await Order.findByIdAndUpdate(event.orderId, {
        status: "REJECTED",
        rejectReason: event.reason,
      });
      console.log(`Order ${event.orderId} -> REJECTED (${event.reason})`);
    }
  },
});

const PORT = process.env.PORT || 3002;

app.listen(PORT, () => {
  console.log(`Order Service running on ${PORT}`);
});