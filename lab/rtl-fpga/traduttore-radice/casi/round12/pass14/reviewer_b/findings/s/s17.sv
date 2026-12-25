module t_s17(input clk, input [7:0] d, output reg [7:0] q, r); //CLK clk=2
event e; always @(posedge clk) begin q = d; end always @(negedge clk) r = q; always @(q[3]) $display("x"); parameter A = 4'b1x0z; wire [3:0] k = A; endmodule
