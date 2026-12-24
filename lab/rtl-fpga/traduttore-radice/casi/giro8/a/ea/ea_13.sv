module ea_13(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [7:0] r1, output reg [7:0] r2, output reg [0:0] r3);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd0; r1 <= 8'd0; r2 <= 8'd1; r3 <= 1'd0; end
    else begin
      t = go | b[0];
      if (clr && go) if (clr && !a[1]) r1 <= go; else r1 <= 8'd12;
      if (clr && go) if (a[0] && go) r1 <= {a[3:0], b};
      r0 <= en;
      if (r3 == 0 && !en) r3 <= r3 + 1;
      if (go) if (a[0] && !t) r1 <= r3 + clr;
    end
endmodule
