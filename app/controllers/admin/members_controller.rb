class Admin::MembersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin, except: [:show, :edit, :update]
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  before_action :check_user_permissions, only: [:show, :edit, :update]
  before_action :require_admin_for_destroy, only: [:destroy]
  
  # Admin only - view all team members
  def index
    @users = current_organization.users.order(:first_name, :last_name)
  end
  
  # Both admin and user can view profiles (with permission check)
  def show
  end
  
  # Admin only - invite new members
  def invite
    @user = User.new
  end
  
  # Admin only - send invitations
  def send_invitation
    @user = User.invite!(user_params, current_user)
    
    if @user.errors.empty?
      redirect_to team_members_path, notice: 'Invitation sent successfully.'
    else
      render :invite
    end
  end
  
  # Both admin and user can edit (with permission check)
  def edit
  end
  
  # Both admin and user can update (with permission check)  
  def update
    if @user.update(user_params)
      redirect_to team_member_path(@user), notice: 'User was successfully updated.'
    else
      render :edit
    end
  end
  
  # Admin only - remove team members
  def destroy
    if @user == current_user
      redirect_to team_members_path, alert: 'You cannot delete yourself.'
    else
      @user.destroy
      redirect_to team_members_path, notice: 'User was successfully removed from the team.'
    end
  end
  
  private
  
  def set_user
    @user = current_organization.users.find(params[:id])
  end
  
  # Admin can edit all fields, regular users can only edit their own basic info
  def user_params
    if current_user.admin?
      params.require(:user).permit(:email, :first_name, :last_name, :role)
    else
      params.require(:user).permit(:first_name, :last_name)
    end
  end
  
  # Users can only view/edit their own profile, admins can view/edit anyone
  def check_user_permissions
    unless current_user.admin? || @user == current_user
      redirect_to team_members_path, alert: 'Access denied. You can only manage your own profile.'
    end
  end
  
  # Only admins can delete users
  def require_admin_for_destroy
    unless current_user.admin?
      redirect_to team_members_path, alert: 'Only administrators can remove team members.'
    end
  end
  
  # Ensure user is admin for admin-only actions
  def require_admin
    unless current_user&.admin?
      redirect_to dashboard_path, alert: 'Access denied. Administrator privileges required.'
    end
  end
end
