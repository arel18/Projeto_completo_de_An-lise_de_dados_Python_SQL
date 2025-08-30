# Projeto_completo_de_Analise_de_dados_Python_SQL

# 🏋️‍♂️ Análise de Dados - Academia Fictícia

Este projeto demonstra como integrar **SQL Server** e **Python** para análise de dados de uma academia fictícia.  
O objetivo é **simular um ambiente real** de BI, onde temos um banco de dados relacional servindo como base e Python sendo usado para análises e visualizações.

---

## 🚀 Tecnologias Utilizadas
- **SQL Server** → modelagem do banco e criação de views para análise.  
- **Python (pandas, matplotlib, pyodbc)** → conexão, manipulação e visualização dos dados.  
- **Jupyter Notebook** → execução das análises e geração de relatórios interativos.  

---

## 📂 Estrutura do Projeto
- `AcademiaDB` → Banco de dados no SQL Server com tabelas normalizadas.  
- `views` → consultas pré-definidas para facilitar análises (ex.: faturamento, ocupação, membros ativos).  
- `Academia_Analise.ipynb` → Notebook com as análises e gráficos.  
- `README.md` → Documentação do projeto (este arquivo).  

---

## 🔗 Conexão com o Banco
A conexão é feita via **ODBC Driver 17**:

```python
conn = pyodbc.connect(
    "DRIVER={ODBC Driver 17 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=AcademiaDB;"
    "UID=seu_usuario;"
    "PWD=sua_senha;"
)
