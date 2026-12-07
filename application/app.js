const http = require("http");

const server = http.createServer((req, res) => {
    res.writeHead(200, {
        "Content-Type": "text/html"
    });

    res.end(`
        <h1>Hello from AWS DevOps CI/CD Pipeline!</h1>
        <p>Application successfully deployed using Jenkins.</p>
    `);
});

server.listen(3000, "0.0.0.0", () => {
    console.log("Application running on port 3000");
});