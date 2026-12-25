// CRC sent with its bits reversed, in a wider bus word
module st2(input clk, input [15:0] crc, input v, output logic [31:0] bus, output logic [31:0] ref_);
  wire [15:0] rev = 16'({<<{crc}});
  always_ff @(posedge clk) if (v) begin
    bus  <= 16'({<<{crc}});
    ref_ <= rev;
  end
endmodule
