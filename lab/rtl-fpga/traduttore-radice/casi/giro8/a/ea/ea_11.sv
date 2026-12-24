module ea_11(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [7:0] r1, output reg [3:0] r2);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 8'd0; r1 <= 8'd1; r2 <= 4'd0; end
    else begin
      t = r0 == 0;
      if (en && !en) if (r2 == 0 && en) r0 <= {a[3:0], b}; else r2 <= 4'd9;
      if (r0 == 0) r0 <= b ^ r1; else if (clr && a[1]) r2 <= r2 + 1;
      r2 <= clr + r2;
    end
endmodule
