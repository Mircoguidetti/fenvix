// crc/scrambler wide with a parameterised function in loops, bit reversal streaming, wide shifts
module v07 #(parameter W=72, parameter logic [31:0] P=32'h04C11DB7)(input logic clk, rst, v, input logic [W-1:0] d, input logic [6:0] sh, output logic [31:0] crc, output logic [W-1:0] q, r, output logic par, output logic [6:0] pop);
  function automatic logic [31:0] nx(logic [31:0] c, logic [W-1:0] x); for (int i=W-1;i>=0;i--) c = {c[30:0], 1'b0} ^ ({32{c[31] ^ x[i]}} & P); return c; endfunction
  always_ff @(posedge clk) if (rst) begin crc <= '1; q <= '0; r <= '0; pop <= '0; par <= 0; end else if (v) begin crc <= nx(crc, d); r <= {<<{d}}; q <= (d << sh) | (d >> (7'(W) - sh)); par <= ^(d & {q[0], q[W-1:1]}); pop <= 7'($countones(d ^ q)); end
endmodule
