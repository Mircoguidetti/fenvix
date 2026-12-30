module f1(input clk, input [7:0] a, output logic [3:0] y); always_ff @(posedge clk) unique case (a) inside [0:9]: y<=1; [10:'h1f], 8'h80: y<=2; 8'b11??_0000: y<=3; default: y<=0; endcase endmodule
