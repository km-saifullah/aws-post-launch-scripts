#!/bin/bash

# Update packages
apt-get update -y
apt-get upgrade -y

# Install Nginx
apt-get install nginx -y

# Get hostname
HOSTNAME=$(hostname)

# Create HTML page
cat <<'EOF' > /var/www/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AWS EC2 Web Server</title>

<style>
body {
    margin: 0;
    padding: 0;
    background: linear-gradient(135deg,#232F3E,#37475A,#FF9900);
    font-family: Arial, Helvetica, sans-serif;
    color: white;
    display: flex;
    justify-content: center;
    align-items: center;
    height: 100vh;
}

.container {
    text-align: center;
    background: rgba(0,0,0,0.35);
    padding: 50px;
    border-radius: 15px;
    box-shadow: 0px 0px 20px rgba(0,0,0,.4);
}

h1{
    font-size:48px;
    margin-bottom:20px;
}

h2{
    color:#FF9900;
}

p{
    font-size:20px;
}

.footer{
    margin-top:30px;
    font-size:16px;
    color:#dddddd;
}
</style>

</head>
<body>

<div class="container">

<h1 id="greeting"></h1>

<h2>Welcome to AWS EC2</h2>

<p>This web server is running on Ubuntu.</p>

<p><strong>Hostname:</strong> <span id="hostname"></span></p>

<p><strong>Current Time:</strong> <span id="time"></span></p>

<div class="footer">
Powered by AWS ☁️
</div>

</div>

<script>

// Insert hostname from server
document.getElementById("hostname").innerHTML = window.location.hostname;

function updateClock(){

    const now = new Date();

    const hour = now.getHours();

    let greeting="";

    if(hour >=5 && hour <12){
        greeting="🌅 Good Morning!";
    }
    else if(hour >=12 && hour <17){
        greeting="☀️ Good Afternoon!";
    }
    else if(hour >=17 && hour <21){
        greeting="🌆 Good Evening!";
    }
    else{
        greeting="🌙 Good Night!";
    }

    document.getElementById("greeting").innerHTML=greeting;

    document.getElementById("time").innerHTML=
        now.toLocaleString();

}

updateClock();

setInterval(updateClock,1000);

</script>

</body>
</html>
EOF

# Start Nginx
systemctl enable nginx
systemctl restart nginx