module s8(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
always_ff @(posedge clk) assert (a != 3 || en) q <= a; else q <= q + 1;
always_ff @(posedge en) assert (a != 3) ; else $display("x");
always_comb begin r = 0; if (q[0]) r = {8{en}}; end
endmodule
