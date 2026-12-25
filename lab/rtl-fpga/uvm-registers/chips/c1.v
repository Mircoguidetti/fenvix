module c1(input clk, input rst, input [31:0] key, input [7:0] d, input [1:0] a,
          output reg [7:0] y, output reg [7:0] z, output reg [7:0] w);
  reg [1:0] mode, sel; reg [7:0] r, va, vb;
  reg [0:7] m [0:3];
  reg [7:0] v;
  wire [7:0] n = r + 8'd1;
  always @* begin
    (* full_case *)
    case (sel)
      2'd0: v = d;
      2'd1: v = ~d;
      2'd2: v = {d[3:0], d[7:4]};
    endcase
  end
  always @(posedge clk) begin
    if (rst) begin mode <= 0; sel <= 0; r <= 0; y <= 0; z <= 0; w <= 0; va <= 0; vb <= 0; end
    else begin
      mode <= mode == 2 ? 0 : mode + 1;
      if (key == 32'hC0DE1234) sel <= mode;
      r <= d; y <= v; z <= n;
      va <= d ^ 8'h5a; vb <= d ^ 8'h5a;
      w <= key == 32'hC0DE1235 ? va - vb : 0;
    end
    m[a] <= d;
  end
endmodule
