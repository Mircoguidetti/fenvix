module m5(input clk, input [4:0] f3, input [1:0] f2, input iv, input [7:0] x, output logic [14:0] d);
 logic [7:0] n; logic [22:0] ub; logic [15:0] acc; logic en_l; always_latch en_l = x[0]; wire gck = clk & en_l;
 always_ff @(posedge gck) acc <= '1;
 always_comb begin d = 0; {d[0], n} = 39'(f3); d[4 + 4*x[0] +: 4] = acc; d[2:1] = (acc[1] << n[1]) + ub; {d[14:12], n} = acc[5:3]; end
 assign ub = ((f2 <= n ? 0 : acc) >> iv);
endmodule
