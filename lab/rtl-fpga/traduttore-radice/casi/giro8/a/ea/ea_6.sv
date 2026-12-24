module ea_6(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [7:0] r1, output reg [3:0] r2, output reg [0:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 1'd1; r1 <= 8'd255; r2 <= 4'd1; r3 <= 1'd1; end
    else begin
      t = en & ~clr;
      if (en && t) r3 <= {a[3:0], b};
      if (t && !en) if (clr) r3 <= r0; else r0 <= r0 + 1;
      if (go && en) r2 <= {a[3:0], b};
      if (en && !t) begin if (a[0]) r1 <= 8'd251; r0 <= b; end
      r1 <= go;
      r2 <= 4'd12;
    end
endmodule
