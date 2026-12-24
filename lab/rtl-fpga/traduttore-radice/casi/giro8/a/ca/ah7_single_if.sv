module ah7_single_if(input clk, input rst, input en, input [7:0] step, output reg [7:0] cnt, output reg seen);
  reg go;
  always @(posedge clk or posedge rst) if (rst) begin cnt <= 8'd5; seen <= 1'b0; end else begin go = en & step[0]; if (go) cnt <= cnt + step; seen <= go; end
endmodule
