module t_tsk(input clk, input e, input [7:0] a, output reg [7:0] y, z);
  task acc(input [7:0] x, output [7:0] o); reg [7:0] s; begin s = s ^ x; o = s; end endtask
  initial acc.s = 0;
  always @(posedge clk) begin acc(a, y); if (e) acc(8'd1, z); end
endmodule
