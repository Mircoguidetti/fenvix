module n5(input clk, input [6:0] k, input [16:1] d, output logic  o, output logic [1:0] p);
 always_ff @(posedge clk) begin o <= d[$signed(k) < 16 ? k : 7'd1];  p <= d[$signed(k) < 15 ? k : 7'd1 +: 2]; end
endmodule
