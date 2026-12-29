module t(input clk, input [3:0] a, output logic [3:0] y); task init(output logic [3:0] o); o = 4'd11; endtask initial begin init(y); $display("x"); end always_ff @(posedge clk) y <= y + a; endmodule
