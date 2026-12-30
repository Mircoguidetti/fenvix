module full8 (input clk, we, input [2:0] wa, ra, input [7:0] d, output reg [7:0] q);
 reg [7:0] m [0:7];
 always @(posedge clk) if (we) m[wa] <= d;
 always @(ra or m[0] or m[1] or m[2] or m[3] or m[4] or m[5] or m[6] or m[7])
  case (ra) 3'd0: q = m[0]; 3'd1: q = m[1]; 3'd2: q = m[2]; 3'd3: q = m[3]; 3'd4: q = m[4]; 3'd5: q = m[5]; 3'd6: q = m[6]; 3'd7: q = m[7]; endcase
endmodule
module full8b (input clk, we, input [2:0] wa, ra, input [7:0] d, output reg [7:0] q);
 reg [7:0] m [0:7];
 always @(posedge clk) if (we) m[wa] <= d;
 always @(ra or m[0] or m[1] or m[2] or m[3] or m[4] or m[5] or m[6] or m[7]) q = m[ra];
endmodule
module full8c (input clk, we, input [2:0] ra, input [7:0] a, b, c, d, output reg [7:0] q);
 always @(ra or a or b or c or d or we)
  case (ra) 3'd0: q = a; 3'd1: q = b; 3'd2: q = c; 3'd3: q = d; 3'd4: q = a^b; 3'd5: q = b^c; 3'd6: q = c^d; 3'd7: q = {8{we}}; endcase
endmodule
