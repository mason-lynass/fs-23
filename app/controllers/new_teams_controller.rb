class NewTeamsController < ApplicationController
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity_response

  # Every team for the current basho, for the Results and Account pages.
  # Sends only the fields those pages read (each rikishi's id, shikona and
  # fs_current, plus the username), using two queries total.
  def index
      teams = NewTeam.joins(:user).order(:id).pluck(
          :id, :basho, :final_score, :percentile,
          :r1_id, :r2_id, :r3_id, :r4_id, :r5_id, :r6_id, :r7_id,
          "users.id", "users.username"
      )

      rikishi_ids = teams.flat_map { |team| team[4, 7] }.uniq
      rikishi = Rikishi.where(id: rikishi_ids).pluck(:id, :shikona, :fs_current)
        .to_h { |id, shikona, fs_current| [id, { id: id, shikona: shikona, fs_current: fs_current }] }

      json = teams.map do |id, basho, final_score, percentile, r1, r2, r3, r4, r5, r6, r7, user_id, username|
          {
              id: id, basho: basho, final_score: final_score, percentile: percentile,
              r1: rikishi[r1], r2: rikishi[r2], r3: rikishi[r3], r4: rikishi[r4],
              r5: rikishi[r5], r6: rikishi[r6], r7: rikishi[r7],
              user: { id: user_id, username: username }
          }
      end

      render json: json, adapter: nil
  end

  def show
      render json: NewTeam.find(params[:id])
  end

  def create
      # this stuff is new as of Jan 2025
      existing_team = NewTeam.find_by(user_id: session[:user_id], basho: params[:basho])

      if existing_team
          render json: existing_team, status: :ok
      else
          team = NewTeam.create!(team_params)
          if team.valid? 
              render json: team, status: :created
          else
              render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
          end
      end
  end

  def destroy
      team = NewTeam.find(params[:id])
      user = User.find_by(id: session[:user_id])
      if (user.id == team.user_id)
          team.destroy
          head :no_content
      else 
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
      end        
  end

  private
  
  def team_params
      params.permit(:user_id, :r1_id, :r2_id, :r3_id, :r4_id, :r5_id, :r6_id, :r7_id, :basho)
  end

  def render_unprocessable_entity_response
      render json: { errors: "Make sure you've picked enough wrestlers!" }, status: :unprocessable_entity
  end
end
