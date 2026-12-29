import express from "express";

const app = express();

app.get("/", (req, res) => {
    res.send("Hello from Express!");
});

app.get("/api/users", (req, res) => {
    res.json([
        { id: 1, name: "Mayank" },
        { id: 2, name: "Alex" }
    ]);
});

app.listen(3000, () => {
    console.log("Express running on port 3000");
});