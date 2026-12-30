module t(input clk, rst, input [15:0][15:0] rq, input [15:0][31:0] d, output logic [15:0][15:0] g, output logic [15:0][31:0] q);
// a crossbar with a pointer for each output, in one clocked process; an input serves one output
logic [3:0] ptr [16]; logic busy [16]; logic gr [16][16];
always_ff @(posedge clk) begin for (int i = 0; i < 16; i++) begin busy[i] = 0; for (int o = 0; o < 16; o++) gr[o][i] = 0; end
 for (int o = 0; o < 16; o++) for (int j = 0; j < 16; j++) begin automatic logic [3:0] i; i = ptr[o] + 4'(j); if (rq[i][o] && !busy[i]) begin gr[o][i] = 1; busy[i] = 1; q[o] <= d[i]; ptr[o] <= rst ? 0 : i + 1; break; end end
 for (int o = 0; o < 16; o++) for (int i = 0; i < 16; i++) g[o][i] <= gr[o][i]; end
endmodule
