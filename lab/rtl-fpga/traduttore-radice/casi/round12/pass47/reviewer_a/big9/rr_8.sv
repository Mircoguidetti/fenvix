module t(input clk, rst, input [7:0][7:0] rq, input [7:0][31:0] d, output logic [7:0][7:0] g, output logic [7:0][31:0] q);
// a crossbar with a pointer for each output, in one clocked process; an input serves one output
logic [2:0] ptr [8]; logic busy [8]; logic gr [8][8];
always_ff @(posedge clk) begin for (int i = 0; i < 8; i++) begin busy[i] = 0; for (int o = 0; o < 8; o++) gr[o][i] = 0; end
 for (int o = 0; o < 8; o++) for (int j = 0; j < 8; j++) begin automatic logic [2:0] i; i = ptr[o] + 3'(j); if (rq[i][o] && !busy[i]) begin gr[o][i] = 1; busy[i] = 1; q[o] <= d[i]; ptr[o] <= rst ? 0 : i + 1; break; end end
 for (int o = 0; o < 8; o++) for (int i = 0; i < 8; i++) g[o][i] <= gr[o][i]; end
endmodule
