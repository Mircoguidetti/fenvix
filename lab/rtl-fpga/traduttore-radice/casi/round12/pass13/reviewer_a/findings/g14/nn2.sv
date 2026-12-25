module nn2(input clk, input [7:0] a, output logic [7:0] y); parameter KIND = 1; logic [7:0] first; always_comb case (KIND) 0: first = 8'h20; 1: first = 8'h40; default: first = 0; endcase logic [7:0] pc; initial pc = first;
 always @(posedge clk) pc <= pc + a; assign y = pc; endmodule
