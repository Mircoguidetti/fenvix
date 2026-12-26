module lat3(input clk, input en, input f, input [7:0] a, output logic [7:0] q, output y);
logic l; always_latch if (en) l = f; 
always_ff @(posedge l) q <= q + a;
assign y = clk ^ q[0];
endmodule
