//C clk=2
module a_task_static(input clk, input [7:0] d, input en, output reg [7:0] q, output reg [7:0] c);
 task bump(input [7:0] x); reg [7:0] cnt; begin if (en) cnt = cnt + x; c <= cnt; end endtask
 always @(posedge clk) begin bump(d); q <= c; end
endmodule
