module n4(input clk, input [3:0] i, input [6:0] k, input [15:0] d, output logic  o, output logic [1:0] p);
 always_ff @(posedge clk) begin o <= d[$signed(k) < 16 ? k : 7'd0];  p <= d[$signed(k) < 15 ? k : 7'd0 +: 2]; end
endmodule
