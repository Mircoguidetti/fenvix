module ea_32(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [7:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 1'd1; r1 <= 8'd0; end
    else begin
      t = go | b[0];
      if (r1 == 0) r1 <= en ^ go;
      if (clr) if (en) r0 <= r0;
      if (go) if (en) begin r0 <= en + clr; r0 <= go; end else if (a[0]) r0 <= clr; else r1 <= r0 + 1;
      if (t && !go) if (t) r0 <= {a[3:0], b};
      if (clr && t) if (b == 4'd3) r0 <= r0 + 1;
      r1 <= r1 + 1;
    end
endmodule
