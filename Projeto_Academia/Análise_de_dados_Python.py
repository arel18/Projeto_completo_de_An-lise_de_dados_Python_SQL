#!/usr/bin/env python
# coding: utf-8

# In[ ]:


# ============================================
# Análise de Dados - Academia Fictícia
# SQL Server + Python (pandas + matplotlib)
# ============================================

# 1) Importação de pacotes
import pyodbc
import pandas as pd
import matplotlib.pyplot as plt

# 2) Conexão ao banco SQL Server
# Ajuste os parâmetros conforme sua instalação
conn = pyodbc.connect(
    "DRIVER={ODBC Driver 17 for SQL Server};"
    "SERVER=localhost;"        # ou nome/IP do servidor
    "DATABASE=AcademiaDB;"     # banco criado no SQL Server
    "UID=seu_usuario;"         # usuário
    "PWD=sua_senha;"           # senha
)

# -------------------------------------------------
# 3) Consulta e Análise 1 - Faturamento Mensal
# -------------------------------------------------
query_faturamento = "SELECT * FROM academia.v_FaturamentoMensal"
df_faturamento = pd.read_sql(query_faturamento, conn)

print("Preview do faturamento mensal:")
print(df_faturamento.head())

# Gráfico de tendência de faturamento
plt.figure(figsize=(8,5))
plt.plot(df_faturamento["Mes"], df_faturamento["Faturamento"], marker="o")
plt.xlabel("Mês")
plt.ylabel("Faturamento (R$)")
plt.title("Faturamento Mensal da Academia")
plt.grid(True)
plt.show()

# -------------------------------------------------
# 4) Consulta e Análise 2 - Ocupação das Sessões
# -------------------------------------------------
query_ocupacao = "SELECT * FROM academia.v_OcupacaoSessoes"
df_ocupacao = pd.read_sql(query_ocupacao, conn)

print("Preview da ocupação das aulas:")
print(df_ocupacao.head())

# Top 5 aulas mais cheias
top_ocupacao = df_ocupacao.sort_values("PercentualOcupacao", ascending=False).head(5)

plt.figure(figsize=(8,5))
plt.bar(top_ocupacao["NomeAula"], top_ocupacao["PercentualOcupacao"])
plt.xlabel("Aula")
plt.ylabel("Ocupação (%)")
plt.title("Top 5 Aulas Mais Procuradas")
plt.show()

# -------------------------------------------------
# 5) Consulta e Análise 3 - Perfil dos Membros Ativos
# -------------------------------------------------
query_membros = "SELECT * FROM academia.v_MembrosAtivos"
df_membros = pd.read_sql(query_membros, conn)

print("Preview dos membros ativos:")
print(df_membros.head())

# Distribuição de idade dos membros
plt.figure(figsize=(8,5))
plt.hist(df_membros["Idade"], bins=10, edgecolor="black")
plt.xlabel("Idade")
plt.ylabel("Número de alunos")
plt.title("Distribuição de Idade dos Alunos Ativos")
plt.show()

# -------------------------------------------------
# Fechar conexão
# -------------------------------------------------
conn.close()

