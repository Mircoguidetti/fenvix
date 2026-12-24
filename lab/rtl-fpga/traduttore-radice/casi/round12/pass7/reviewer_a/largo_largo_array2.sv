module t(input clk, input [71:0] d, input s, output [71:0] y);
 logic [71:0] r [2]; assign y = r[1] ^ r[0]; 
 always_ff @(posedge clk) begin r[1] <= {r[1][3:0], r[1][71:4]} + d; r[1][35:0] <= r[1][71:36]; if (s) r[1][71:36] <= r[1][35:0]; r[0] <= d; end
endmodule
