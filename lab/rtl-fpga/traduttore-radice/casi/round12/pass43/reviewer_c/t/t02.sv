module t02(input clk, input [63:0] a, input [5:0] s, output logic [63:0] y, output logic [127:0] z); // barrel stage with generate names & part select negative step
 logic [63:0] st [7]; assign st[0] = a; for (genvar i=0;i<6;i++) begin : gs assign st[i+1] = s[i] ? {st[i][63-(1<<i):0], st[i][63 -: (1<<i)]} : st[i]; end assign y = st[6]; assign z = 128'(a) << s*2; endmodule
