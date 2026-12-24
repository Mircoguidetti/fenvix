//C clk=2
module q_casein(input [7:0] d, output reg [2:0] y); always_comb case (d) inside 8'd1, 8'd2: y = 1; [8'd10:8'd20]: y = 2; 8'b1???_??01: y = 3; [8'h80:$]: y = 4; default: y = 0; endcase endmodule
