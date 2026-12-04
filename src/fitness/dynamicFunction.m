function Fdyn = dynamicFunction(trajectory, env, params, AC, RAC, TAC, OAC, CRC, CA)

% Equation 3:
Fconst = constraintFunction(AC, RAC, TAC,OAC,CRC, CA);
Fobj = objectiveFunction(trajectory, env, params);
Fdyn = Fobj + Fconst;

end