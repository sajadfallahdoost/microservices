import amqplib from "amqplib";

const amqpUrl = process.env.AMQP_URL || "amqp://guest:guest@rabbitmq:5672/";

async function main() {
  const conn = await amqplib.connect(amqpUrl);
  const ch = await conn.createChannel();
  await ch.assertExchange("orders", "topic", { durable: true });
  const q = await ch.assertQueue("notification.email", { durable: true });
  await ch.bindQueue(q.queue, "orders", "order.*");
  await ch.consume(q.queue, (msg) => {
    if (!msg) return;
    console.log("[notify] received", msg.fields.routingKey, msg.content.toString());
    ch.ack(msg);
  });
  console.log("Notification service listening on RabbitMQ...");
}

main().catch((err) => {
  console.error("Notification service error", err);
  process.exit(1);
});

