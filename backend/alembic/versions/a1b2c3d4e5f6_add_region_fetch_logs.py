"""Add region_fetch_logs table

Revision ID: a1b2c3d4e5f6
Revises: 354bc0ea32fb
Create Date: 2026-02-18 20:00:00.000000

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = 'a1b2c3d4e5f6'
down_revision = '354bc0ea32fb'
branch_labels = None
depends_on = None


def upgrade() -> None:
    conn = op.get_bind()
    from sqlalchemy import inspect
    insp = inspect(conn)
    if 'region_fetch_logs' not in insp.get_table_names():
        op.create_table(
            'region_fetch_logs',
            sa.Column('id', sa.String(), nullable=False),
            sa.Column('region_key', sa.String(), nullable=False),
            sa.Column('fetch_type', sa.String(), nullable=False),
            sa.Column('results_count', sa.Integer(), server_default='0'),
            sa.Column('fetched_at', sa.DateTime(), nullable=True),
            sa.PrimaryKeyConstraint('id'),
        )
        op.create_index('ix_region_fetch_logs_region_key', 'region_fetch_logs', ['region_key'], unique=True)


def downgrade() -> None:
    op.drop_index('ix_region_fetch_logs_region_key', table_name='region_fetch_logs')
    op.drop_table('region_fetch_logs')
