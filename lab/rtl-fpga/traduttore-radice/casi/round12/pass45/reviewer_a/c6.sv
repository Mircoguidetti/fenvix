module c6(input clk, rst, input [63:0] d, input [5:0] sh, input [2:0] op, output logic [63:0] y, output logic [6:0] pc, output logic [7:0] ecc, output logic signed [31:0] dv, output logic [31:0] cr);
 function automatic logic [31:0] crc(input logic [31:0] c, input logic [63:0] x); foreach (x[i]) c = {c[30:0], 1'b0} ^ ({32{c[31] ^ x[i]}} & 32'h04C11DB7); return c; endfunction
 always_ff @(posedge clk) if (rst) begin y <= '0; cr <= '1; end else begin
  case (op) 0: y <= {d, d} >> sh; 1: y <= $signed(d) >>> sh; 2: y <= {<<8{d}}; 3: y <= {<<{d}}; 4: for (int i = 0; i < 8; i++) y[i*8 +: 8] <= d[(7 - (i ^ sh[2:0]))*8 +: 8]; 5: y <= d <<< sh | d >> (64 - sh); default: y[sh -: 1] <= ~y[sh]; endcase
  cr <= crc(cr, d); end
 assign pc = 7'($countones(d)); always_comb for (int i = 0; i < 8; i++) ecc[i] = ^(d & {8{8'(8'h1d << i)}});
 assign dv = $signed(d[31:0]) / $signed({{24{d[39]}}, d[39:33], 1'b1}) + $signed(d[31:0]) % 32'sd7;
endmodule
