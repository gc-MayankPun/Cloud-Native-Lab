import express from "express";

const app = express();

const PORT = process.env.PORT || 3000;

app.get("/", (req, res) => {
    res.send(`Hello from backend running on port ${PORT}`);
});

app.get("/api/users", (req, res) => {
    res.json({
        server: PORT,
        users: [
            { id: 1, name: "Mayank" },
            { id: 2, name: "Alex" }
        ]
    });
});

app.listen(PORT, () => {
    console.log(`Express server running on port ${PORT}`);
});
