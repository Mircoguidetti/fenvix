module t(input clk, input [7:0] d, output logic [31:0] o);
function automatic [8191:0] mk(input [31:0] poly); reg [31:0] c; for (int i=0;i<256;i++) begin c = i; for (int k=0;k<8;k++) c = c[0] ? (c>>1) ^ poly : c >> 1; mk[i*32 +: 32] = c; end endfunction
localparam [8191:0] A = mk(32'hedb88320), B = mk(32'h82f63b78);
always_ff @(posedge clk) o <= (o>>8) ^ A[{o[7:0]^d,5'b0} +: 32] ^ B[{d,5'b0} +: 32]; endmodule