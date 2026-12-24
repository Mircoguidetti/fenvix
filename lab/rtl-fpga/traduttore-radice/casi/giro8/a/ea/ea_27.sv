module ea_27(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [3:0] r1, output reg [7:0] r2);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 1'd1; r1 <= 4'd0; r2 <= 8'd255; end
    else begin
      t = r0 == 0;
      if (clr && !en) if (t) r1 <= r1 + 1; else r1 <= r1 + r0;
      r2 <= 8'd54;
      r2 <= clr + go;
    end
endmodule
