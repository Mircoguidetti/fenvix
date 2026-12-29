module lsu(input logic clk, input logic [31:0] addr, wdata, input logic [2:0] f3, input logic we, re, output logic [31:0] q, output logic mis);
  logic [31:0] m [0:255]; logic [31:0] w; logic [1:0] o; logic [2:0] f; logic [3:0] be; logic [31:0] sd;
  assign mis = (f3[1:0] == 1 && addr[0]) || (f3[1:0] == 2 && |addr[1:0]);
  always_comb begin be = f3[1:0] == 0 ? 4'b1 << addr[1:0] : f3[1:0] == 1 ? 4'b11 << addr[1:0] : 4'hf; sd = wdata << {addr[1:0], 3'b0}; end
  always_ff @(posedge clk) begin
    if (we && !mis) for (int i = 0; i < 4; i++) if (be[i]) m[addr[9:2]][8*i+:8] <= sd[8*i+:8];
    if (re) begin w <= m[addr[9:2]]; o <= addr[1:0]; f <= f3; end
  end
  wire [7:0] by = w[8*o +: 8]; wire [15:0] hw = w[16*o[1] +: 16];
  always_comb case (f) 3'b000: q = 32'(signed'(by)); 3'b001: q = 32'(signed'(hw)); 3'b100: q = 32'(by); 3'b101: q = 32'(hw); default: q = w; endcase
endmodule
