module t(input clk, input [1:0] k, input [7:0] v, output reg [7:0] h);
  task decode(input [1:0] k, input [7:0] v, output [7:0] r);
    case (k)
      2'd0: r = v;
      2'd1: r = ~v;
    endcase
  endtask
  always @(posedge clk) decode(k, v, h);
endmodule
