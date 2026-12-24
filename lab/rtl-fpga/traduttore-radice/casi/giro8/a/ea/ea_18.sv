module ea_18(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [3:0] r0, output reg [7:0] r1);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 4'd0; r1 <= 8'd255; end
    else begin
      t = ^a;
      r0 <= en ^ go;
      r0 <= r0 + 1;
      if (clr && !a[1]) r0 <= en ^ clr;
      if (en && !en) if (en) r1 <= r0 + b;
    end
endmodule
