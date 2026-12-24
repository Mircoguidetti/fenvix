module ea_3(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [0:0] r1, output reg [0:0] r2, output reg [0:0] r3);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 1'd1; r1 <= 1'd1; r2 <= 1'd1; r3 <= 1'd0; end
    else begin
      t = ^a;
      if (en) r0 <= r1 + 1;
      if (a[0]) if (a[0] && !t) r1 <= clr; else r2 <= 1'd1;
      r2 <= {a[3:0], b};
    end
endmodule
