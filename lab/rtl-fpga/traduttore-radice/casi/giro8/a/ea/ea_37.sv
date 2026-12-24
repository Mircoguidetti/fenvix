module ea_37(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [0:0] r1, output reg [0:0] r2, output reg [0:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 8'd0; r1 <= 1'd1; r2 <= 1'd0; r3 <= 1'd0; end
    else begin
      t = go | b[0];
      if (r0 == 0) if (r3 == 0) r3 <= {a[3:0], b};
      r2 <= {a[3:0], b};
      if (clr && !en) if (a[0]) r3 <= r1 + 1;
    end
endmodule
