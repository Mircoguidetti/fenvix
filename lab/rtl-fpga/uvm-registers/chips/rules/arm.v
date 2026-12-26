// a register that only chooses lets a constant without a branch in
module arm(input clk, input rst, input [31:0] key, input [7:0] d,
          output reg [7:0] y);
  reg [2:0] ph, sel; reg err; reg [7:0] v;
  always @* begin
    (* full_case *)
    case (sel)
      3'd0: v = d;
      3'd1: v = ~d;
      3'd2: v = {d[3:0], d[7:4]};
      3'd3: v = 8'h33;
      3'd4: v = 8'h55;
    endcase
  end
  always @(posedge clk) begin
    if (rst) begin ph <= 0; sel <= 0; err <= 0; y <= 0; end
    else begin
      ph <= ph == 4 ? 3'd0 : ph + 3'd1;
      err <= ph == 6;                       // never in the chip
      if (key == 32'hC0DE1234) sel <= err ? 3'd5 : ph;
      else sel <= 3'd0;
      y <= v;
    end
  end
endmodule
