# zhttps

<img width="1920" height="1200" alt="2026-12-06-194034_hyprshot" src="https://github.com/user-attachments/assets/d94f7397-5695-4da6-b9ac-0fc1f8128b2f" />
A small plain http server written zig!

## Overview

This is a simple and plain http server written in zig with routes, query parsing and POST echo.

## Build and run

> You would need zig v0.17.1 for this, was written in it!

- git clone the repository and cd into it

```
git clone https://github.com/lxsh-S/zhttps.git
cd zhttps/
```

- Compile the binary

```
zig build -Doptimize=ReleaseFast
```

- Run it

```

./zig-out/bin/zig_bf
```

## Download from releases page

You get the compiled binary from the releases page. Follow this to make it executable

```
cd Downloads/
chmod +x zhttps
```

Now follow the guide in `Usage` section

## Usage

This is the workflow I recommend using!

- Open a terminal window, run the binary

> if you downloaded the binary from releases page

```
./zhttps
```

> if you have build using zig

```
./zig-out/bin/zhttps
```

- Open a second terminal and first POST your name. And ofc we will be using curl

```
curl -d "YOUR_NAME_HERE" http://127.0.0.1:8000/echo
```

- Check the `/hello` route now!

```
curl "http://127.0.0.1:8000/hello?name=YOUR_NAME_HERE"
```

- Additionally you can check this [didnt have a reason to add this route anyway, it was just for testing]

```
curl -i http://127.0.0.1:8000/nope
```

### Expected results

- If you have run the commands above correctly this is what youll see

```
# Ran command 1
You sent 'x' number of bytes: YOUR_NAME_HERE

# Ran command 2
Hello, YOUR_NAME_HERE
# or if you didnt pass a name (curl http://127.0.0.1:8000/hello)
Hello, stranger!

# Ran command 3
Nothing at nope
```

## AI disclosure

As im new to this, I had asked opencode's agent to review my code and make no changes to the files thats all
