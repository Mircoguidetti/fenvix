module t(input clk, rst, input [2:0][2:0] rq, input [2:0][31:0] d, output logic [2:0][2:0] g, output logic [2:0][31:0] q);
// a crossbar with a pointer for each output, in one clocked process; an input serves one output
logic [1:0] ptr [3]; logic busy [3]; logic gr [3][3];
always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) begin busy[i] = 0; for (int o = 0; o < 3; o++) gr[o][i] = 0; end
 for (int o = 0; o < 3; o++) for (int j = 0; j < 3; j++) begin automatic logic [1:0] i; i = ptr[o] + 2'(j); if (rq[i][o] && !busy[i]) begin gr[o][i] = 1; busy[i] = 1; q[o] <= d[i]; ptr[o] <= rst ? 0 : i + 1; break; end end
 for (int o = 0; o < 3; o++) for (int i = 0; i < 3; i++) g[o][i] <= gr[o][i]; end
endmodule
