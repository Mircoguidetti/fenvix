module ea_17(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [7:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd1; r1 <= 8'd255; end
    else begin
      t = en & ~clr;
      r1 <= go ^ r0;
      r1 <= r0 + 1;
      if (clr) r0 <= r0 + 1;
      if (t) if (t && a[1]) r1 <= en ^ clr; else if (clr) begin r1 <= {a[3:0], b}; r1 <= 8'd62; end
    end
endmodule
