module ea_7(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [3:0] r1, output reg [0:0] r2, output reg [7:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 1'd1; r1 <= 4'd0; r2 <= 1'd1; r3 <= 8'd0; end
    else begin
      t = a == 8'd9;
      if (b == 4'd3) begin r3 <= r3 + 1; r1 <= r0 + 1; end
      r2 <= r1 ^ en;
      if (t && !en) if (t) r2 <= {a[3:0], b}; else r2 <= 1'd0;
      if (a[0]) if (t && en) begin r1 <= r2 + 1; r3 <= r0; end else if (t && !a[1]) r1 <= r2 + r0;
    end
endmodule
