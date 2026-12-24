module ea_1(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [3:0] r1, output reg [0:0] r2);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 8'd255; r1 <= 4'd1; r2 <= 1'd0; end
    else begin
      t = a == 8'd9;
      if (en && t) if (t && go) r1 <= en ^ clr;
      if (b == 4'd3) if (clr) r2 <= go + go;
      if (clr) if (a[0] && !en) r1 <= r2 + 1;
      r0 <= b + go;
      r0 <= 8'd253;
    end
endmodule
