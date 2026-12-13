class OldTeamsController < ApplicationController
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity_response

  def show
      render json: OldTeam.find(params[:id])
  end

  # For each basho the logged-in user played, where their team placed
  # (by final_score) and how many teams there were in total.
  def ranks
      user = User.find_by(id: session[:user_id])
      return render json: { errors: ["Not logged in"] }, status: :unauthorized unless user

      # ROW_NUMBER with an id tie-break matches how the Account page used to
      # order teams in the browser; COALESCE treats a missing score as 0 like it did.
      ranked = OldTeam
        .where(basho: OldTeam.where(user_id: user.id).select(:basho))
        .select(<<~SQL.squish)
          user_id, basho,
          ROW_NUMBER() OVER (PARTITION BY basho ORDER BY COALESCE(final_score, 0) DESC, id) AS rank,
          COUNT(*) OVER (PARTITION BY basho) AS team_count
        SQL

      ranks = OldTeam.from(ranked, :old_teams)
        .where(user_id: user.id)
        .order(basho: :desc)
        .pluck(:basho, :rank, :team_count)
        .map { |basho, rank, team_count| { basho: basho, rank: rank, team_count: team_count } }

      render json: ranks, adapter: nil
  end

end
