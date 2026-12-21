FROM python:3.14 
COPY . .
RUN pip install uv
RUN uv sync
CMD ["uv", "run", "fastapi", "run"]
