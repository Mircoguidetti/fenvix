module ea_12(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [0:0] r1, output reg [0:0] r2, output reg [0:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 8'd0; r1 <= 1'd0; r2 <= 1'd0; r3 <= 1'd0; end
    else begin
      t = go | b[0];
      if (r1 == 0) if (r1 == 0 && a[1]) r1 <= {a[3:0], b};
      r2 <= go;
      if (a[0]) if (r0 == 0) r3 <= b ^ go; else if (go) r1 <= go ^ b;
      if (go && en) if (t) r3 <= {a[3:0], b};
      r3 <= r0 + 1;
    end
endmodule
