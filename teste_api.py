import requests

# Testar se a API está online
response = requests.get("http://127.0.0.1:5000/")
print("✅ API ONLINE:", response.json()['status'])

# Testar detecção com uma imagem
# Coloque uma imagem de teste na pasta
files = {'image': open('teste.jpg', 'rb')}
response = requests.post("http://127.0.0.1:5000/detect", files=files)
print("📊 Resultado:", response.json())