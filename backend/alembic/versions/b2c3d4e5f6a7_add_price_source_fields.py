"""Add price source, confidence_score, source_ref fields

Revision ID: b2c3d4e5f6a7
Revises: a1b2c3d4e5f6
Create Date: 2026-02-21 10:00:00.000000

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = 'b2c3d4e5f6a7'
down_revision = 'a1b2c3d4e5f6'
branch_labels = None
depends_on = None


def upgrade() -> None:
    conn = op.get_bind()
    from sqlalchemy import inspect
    insp = inspect(conn)

    existing_cols = [c['name'] for c in insp.get_columns('prices')]

    if 'source' not in existing_cols:
        op.add_column('prices', sa.Column('source', sa.String(), server_default='manual', nullable=False))

    if 'confidence_score' not in existing_cols:
        op.add_column('prices', sa.Column('confidence_score', sa.Integer(), server_default='50', nullable=False))

    if 'source_ref' not in existing_cols:
        op.add_column('prices', sa.Column('source_ref', sa.String(), nullable=True))


def downgrade() -> None:
    op.drop_column('prices', 'source_ref')
    op.drop_column('prices', 'confidence_score')
    op.drop_column('prices', 'source')
