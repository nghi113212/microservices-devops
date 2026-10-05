import express from "express";
import mongoose from "mongoose";
import { Kafka } from "kafkajs";
import "dotenv/config";
import * as dns from "node:dns";
import cors from "cors";
import { generateAuthToken } from 'aws-msk-iam-sasl-signer-js';

dns.setServers(["127.0.0.11", "1.1.1.1"]);

const app = express();

app.use(cors());
app.use(express.json());

// MongoDB Connection
await mongoose.connect(process.env.DATABASE_URI);
console.log("MongoDB Connected");

// Kafka Connection
const kafka = new Kafka({
  clientId: "inventory-service",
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
const consumer = kafka.consumer({
  groupId: "inventory-group",
});

await producer.connect();
await consumer.connect();

console.log("Kafka Connected");

// Inventory Model
const Inventory = mongoose.model(
  "Inventory",
  new mongoose.Schema({
    productId: String,
    stock: Number,
  })
);

// Health
app.get("/api/health", (req, res) => {
  res.json({
    service: "inventory-service",
    status: "UP",
  });
});

// Get all inventory
app.get("/api/inventory", async (req, res) => {
  const inventory = await Inventory.find();
  res.json(inventory);
});

// Subscribe to Kafka topics
await consumer.subscribe({
  topic: "products.created",
  fromBeginning: false,
});

await consumer.subscribe({
  topic: "orders.created",
  fromBeginning: false,
});

// Consume messages from Kafka topics
await consumer.run({
  eachMessage: async ({ topic, message }) => {
    const event = JSON.parse(message.value.toString());

    // Product Created
    if (topic === "products.created") {
      const existed = await Inventory.findOne({
        productId: event.productId,
      });

      if (existed) {
        console.log("Inventory already exists");
        return;
      }

      await Inventory.create({
        productId: event.productId,
        stock: event.stock,
      });

      console.log("Inventory created");
      return;
    }

    // Order Created
    if (topic === "orders.created") {
      const inventory = await Inventory.findOne({
        productId: event.productId,
      });

      if (!inventory) {
        console.log("Product not found");

        await producer.send({
          topic: "orders.rejected",
          messages: [
            {
              value: JSON.stringify({
                orderId: event.orderId,
                reason: "PRODUCT_NOT_FOUND",
              }),
            },
          ],
        });

        return;
      }

      if (inventory.stock < event.quantity) {
        console.log("Out of stock");

        await producer.send({
          topic: "orders.rejected",
          messages: [
            {
              value: JSON.stringify({
                orderId: event.orderId,
                reason: "OUT_OF_STOCK",
              }),
            },
          ],
        });

        return;
      }

      inventory.stock -= event.quantity;
      await inventory.save();

      console.log("Stock updated");

      await producer.send({
        topic: "orders.confirmed",
        messages: [
          {
            value: JSON.stringify({
              orderId: event.orderId,
            }),
          },
        ],
      });

      console.log("Published orders.confirmed");
    }
  },
});


const PORT = process.env.PORT || 3003;

app.listen(PORT, () => {
  console.log(`Inventory Service running on port ${PORT}`);
});