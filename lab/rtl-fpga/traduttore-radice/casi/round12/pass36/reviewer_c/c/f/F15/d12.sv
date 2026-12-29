module t(input logic [7:0] a, output logic [7:0] y); always_comb case (a) inside [8'd0:8'd9]: y = 1; 8'b1???_0001: y = 2; default: y = 0; endcase endmodule
