module pp7(input clk, input [7:0] a, output logic [7:0] y); wire t = 1; logic [7:0] c; logic k; always @(posedge t) k = 1; always @(posedge k) c = 5; always @(posedge clk) y <= c + a; endmodule
