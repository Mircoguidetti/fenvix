module ea_25(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [0:0] r1, output reg [0:0] r2);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd0; r1 <= 1'd1; r2 <= 1'd0; end
    else begin
      t = r0 == 0;
      if (go) if (clr && !en) r1 <= r0 + 1; else r1 <= b;
      if (clr) if (en && !t) r0 <= r0; else r2 <= b + a;
      r2 <= clr ^ a;
    end
endmodule
