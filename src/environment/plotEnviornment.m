function plotEnviornment(env)
    figure;
    surf(env.X,env.Y,env.Z);
    xlabel('X coord');
    ylabel('Y coord');
    zlabel('Z coord');
    shading interp;
    title('Environment');

    colormap("parula");
    colorbar;
    
    xlim(env.xLim);
    ylim(env.yLim);
    zlim(env.zLim);
    grid on;
    view(45,30);
end