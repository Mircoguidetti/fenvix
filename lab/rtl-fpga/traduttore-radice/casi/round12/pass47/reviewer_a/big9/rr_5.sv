module t(input clk, rst, input [4:0][4:0] rq, input [4:0][31:0] d, output logic [4:0][4:0] g, output logic [4:0][31:0] q);
// a crossbar with a pointer for each output, in one clocked process; an input serves one output
logic [2:0] ptr [5]; logic busy [5]; logic gr [5][5];
always_ff @(posedge clk) begin for (int i = 0; i < 5; i++) begin busy[i] = 0; for (int o = 0; o < 5; o++) gr[o][i] = 0; end
 for (int o = 0; o < 5; o++) for (int j = 0; j < 5; j++) begin automatic logic [2:0] i; i = ptr[o] + 3'(j); if (rq[i][o] && !busy[i]) begin gr[o][i] = 1; busy[i] = 1; q[o] <= d[i]; ptr[o] <= rst ? 0 : i + 1; break; end end
 for (int o = 0; o < 5; o++) for (int i = 0; i < 5; i++) g[o][i] <= gr[o][i]; end
endmodule
