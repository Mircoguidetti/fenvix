module ea_36(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [0:0] r1, output reg [7:0] r2, output reg [7:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 1'd0; r1 <= 1'd1; r2 <= 8'd255; r3 <= 8'd255; end
    else begin
      t = a == 8'd9;
      if (go && t) r0 <= 1'd0; else if (en) r3 <= 8'd47;
      if (go && !t) if (clr && en) r2 <= 8'd245; else r1 <= {a[3:0], b};
      r3 <= {a[3:0], b};
      if (en) r1 <= a ^ r1; else if (r0 == 0) r2 <= a ^ r3;
      if (t) r3 <= r2;
    end
endmodule
