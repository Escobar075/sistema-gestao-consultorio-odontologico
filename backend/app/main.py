from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.core.config import settings
from app.db.database import Base, engine, SessionLocal, enforce_audit_immutability
from app.models.models import Configuracao
from app.routers import auth, dashboard, pacientes, consultas, configuracoes


@asynccontextmanager
async def lifespan(_: FastAPI):
    Base.metadata.create_all(bind=engine)
    enforce_audit_immutability()
    with SessionLocal() as db:
        if not db.query(Configuracao).first():
            db.add(Configuracao(id=1))
            db.commit()
    yield


app = FastAPI(title="OdontoGestão API (LGPD Ready)", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[settings.FRONTEND_ORIGIN],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(dashboard.router)
app.include_router(pacientes.router)
app.include_router(consultas.router)
app.include_router(configuracoes.router)


@app.get("/health")
def health():
    return {"status": "ok"}
