"""add price_votes table

Revision ID: c3d4e5f6a7b8
Revises: b2c3d4e5f6a7
Create Date: 2026-02-21

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = 'c3d4e5f6a7b8'
down_revision = 'b2c3d4e5f6a7'
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        'price_votes',
        sa.Column('id', sa.String(), nullable=False),
        sa.Column('price_id', sa.String(), sa.ForeignKey('prices.id'), nullable=False),
        sa.Column('user_id', sa.String(), sa.ForeignKey('users.id'), nullable=False),
        sa.Column('vote', sa.String(), nullable=False),
        sa.Column('created_at', sa.DateTime(), nullable=True),
        sa.PrimaryKeyConstraint('id'),
        sa.UniqueConstraint('price_id', 'user_id', name='uq_price_user_vote'),
    )
    op.create_index('idx_price_vote_price_id', 'price_votes', ['price_id'])
    op.create_index('idx_price_vote_user_id', 'price_votes', ['user_id'])


def downgrade() -> None:
    op.drop_index('idx_price_vote_user_id', table_name='price_votes')
    op.drop_index('idx_price_vote_price_id', table_name='price_votes')
    op.drop_table('price_votes')
