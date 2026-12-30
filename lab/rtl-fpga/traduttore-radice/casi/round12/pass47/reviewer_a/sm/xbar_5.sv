module t(input clk, rst_n, input [4:0] v, input [4:0][2:0] dst, input [4:0][127:0] d, output logic [4:0] ov, rdy, output logic [4:0][127:0] q);
logic [2:0] ptr [5]; logic [4:0] g [5];
for (genvar o = 0; o < 5; o++) begin : go
 logic [4:0] rq; always_comb for (int i = 0; i < 5; i++) rq[i] = v[i] && dst[i] == 3'(o);
 always_comb begin g[o] = '0; for (int j = 0; j < 5; j++) begin automatic logic [2:0] s = 3'((32'(ptr[o]) + j) % 5); if (rq[s]) begin g[o][s] = 1'b1; break; end end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr[o] <= 0; ov[o] <= 0; q[o] <= 0; end else begin ov[o] <= |rq; for (int i = 0; i < 5; i++) if (g[o][i]) begin q[o] <= d[i]; ptr[o] <= 3'((i + 1) % 5); end end
end
always_comb begin rdy = '0; for (int o = 0; o < 5; o++) rdy |= g[o]; end
endmodule
