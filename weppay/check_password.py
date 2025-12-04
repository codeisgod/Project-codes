import bcrypt

hashed = b"$2a$10$Lxpa8JFbDhmLAwAU9RKrMO37oeQLchGDzf6mf4GKyiLG9OmUuzZqW"
password = "admin123".encode()

if bcrypt.checkpw(password, hashed):
    print("Password is correct")
else:
    print("Wrong password")
