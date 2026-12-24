module f20_str_logic(input clk, input [7:0] a, output reg [7:0] q); parameter S = "Hi"; always @(posedge clk) q <= (a == S[7:0]) ? S[15:8] : "A" + a; 
endmodule
