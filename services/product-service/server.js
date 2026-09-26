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
  clientId: "product-service",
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
console.log("Kafka Connected");

// Product Model
const Product = mongoose.model(
  "Product",
  new mongoose.Schema({
    name: String,
    price: Number,
  })
);

// Health
app.get("/api/health", (req, res) => {
  res.json({
    service: "product-service",
    status: "UP",
  });
});

// CRUD APIs
app.post("/api/products", async (req, res) => {
  const { name, price, stock } = req.body;

  // Save Product
  const product = await Product.create({
    name,
    price,
  });

  // publish event for inventory-service
  await producer.send({
    topic: "products.created",
    messages: [
      {
        value: JSON.stringify({
          productId: product._id.toString(),
          stock,
        }),
      },
    ],
  });

  console.log("Published products.created");

  res.status(201).json(product);
});

// Get all products
app.get("/api/products", async (req, res) => {
  const products = await Product.find();
  res.json(products);
});

// Update product
app.put("/api/products/:id", async (req, res) => {
  const product = await Product.findByIdAndUpdate(
    req.params.id,
    req.body,
    { new: true }
  );

  if (!product) {
    return res.status(404).json({
      message: "Product not found",
    });
  }

  res.json(product);
});

// Delete product
app.delete("/api/products/:id", async (req, res) => {
  const product = await Product.findByIdAndDelete(req.params.id);

  if (!product) {
    return res.status(404).json({
      message: "Product not found",
    });
  }

  res.json({
    message: "Deleted successfully",
  });
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`Product Service running on ${PORT}`);
});