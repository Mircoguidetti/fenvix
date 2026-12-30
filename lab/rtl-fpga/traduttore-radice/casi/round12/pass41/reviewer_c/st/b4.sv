module b4(input clk, input [1:0] h, t, input pu, input [7:0] d, output logic [7:0] y, output logic e); logic [3:0][7:0] q; logic [3:0] v;
always_ff @(posedge clk) begin if (pu) begin q[(h + 1) % 4] <= d; v[(h + 1) % 4] <= 1; end if (v[t]) v[t] <= 0; y <= q[t]; end assign e = |v; endmodule
