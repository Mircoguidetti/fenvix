module x_parameter_plain(input clk, input [1:0] s, input [3:0] a, output reg [3:0] q, output reg [7:0] p);
  localparam [3:0] DC = 4'bxx01;
  localparam [7:0] D2 = {DC, 4'b1x0x};
  always @(posedge clk) begin case (s) 2'd0: q <= a; 2'd1: q <= ~a; 2'd2: q <= DC; default: q <= 4'bxxxx; endcase p <= s[0] ? D2 : {a, a}; end
endmodule
