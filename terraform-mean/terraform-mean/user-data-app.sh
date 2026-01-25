#!/bin/bash
apt-get update -y
apt-get install -y nginx nodejs npm git curl

# Node.js app simple MEAN
mkdir /app && cd /app
npm init -y
npm install express mongoose cors

cat > server.js << 'EOF'
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const app = express();

app.use(cors());
app.use(express.json());

mongoose.connect('mongodb://${MONGODB_IP}:27017/mean', { 
  auth: { username: 'meanuser', password: 'meanpass' },
  authSource: 'admin'
});

const Note = mongoose.model('Note', { content: String });

app.get('/api/notes', async (req, res) => {
  const notes = await Note.find({});
  res.json(notes);
});

app.post('/api/notes', async (req, res) => {
  const note = new Note({ content: req.body.content });
  await note.save();
  res.json(note);
});

app.listen(3000, () => console.log('MEAN App on port 3000'));
EOF

node server.js &

# Nginx proxy
cat > /etc/nginx/sites-available/mean << EOF
server {
  listen 80;
  location /api/ {
    proxy_pass http://localhost:3000/;
  }
  location / {
    root /usr/share/nginx/html;
    index index.html;
  }
}
EOF

ln -s /etc/nginx/sites-available/mean /etc/nginx/sites-enabled/
rm /etc/nginx/sites-enabled/default
systemctl restart nginx
