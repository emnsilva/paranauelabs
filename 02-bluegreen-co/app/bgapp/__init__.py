from flask import Flask
from prometheus_flask_instrumentator import Instrumentator
from .config import Config
from .extensions import db

def create_app(config_class=Config):
    app = Flask(__name__)
    app.config.from_object(config_class)

    # Inicializa extensões
    db.init_app(app)

    # Registra rotas
    from .routes import bp as main_bp
    app.register_blueprint(main_bp)

    # Instrumenta a aplicação para expor a rota /metrics
    # Isso é essencial para que o Prometheus colete os dados
    Instrumentator().instrument(app).expose(app)

    return app