#!/bin/bash

# 1. Install cloudflared (Quick Tunnel CLI) if not present
if ! command -v cloudflared &> /dev/null; then
    echo "Installing cloudflared..."
    wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
    sudo dpkg -i cloudflared-linux-amd64.deb
    rm cloudflared-linux-amd64.deb
fi

# 2. Setup Node.js Project
echo "Initializing Node.js proxy..."
npm init -y
npm install express

# 3. Create the Server
cat << EOF > server.js
const express = require('express');
const app = express();
const port = 3000;

app.get('/', (req, res) => {
  res.send('proxy');
});

app.listen(port, () => {
  console.log(\`Server listening on port \${port}\`);
});
EOF

# 4. Run Server and Cloudflare Quick Tunnel
echo "Starting server and generating Quick Tunnel URL..."
node server.js & 
sleep 2

# This starts a "TryCloudflare" tunnel without an account
cloudflared tunnel --url http://localhost:3000
