module t(input [1:0] a, b, output reg [7:0] q);
task tt; output [7:0] z; begin z = 0; repeat (a + b) z = z + 1; end endtask
always @* tt(q);
endmodule
