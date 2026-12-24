module ea_30(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [3:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 1'd0; r1 <= 4'd0; end
    else begin
      t = go | b[0];
      if (en && !a[1]) r1 <= r1 ^ go;
      if (t) if (en) r1 <= r1 + 1;
      if (go) if (clr) r0 <= r1 + 1;
      if (clr) r1 <= {a[3:0], b};
    end
endmodule
