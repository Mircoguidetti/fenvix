module m3(input clk, input [7:0] a, output logic [7:0] q);
  wire [7:0] base = 8'd16; logic [7:0] q0 = base + 8'd4; 
  always_ff @(posedge clk) begin q0 <= q0 + a; end assign q = q0;
endmodule
