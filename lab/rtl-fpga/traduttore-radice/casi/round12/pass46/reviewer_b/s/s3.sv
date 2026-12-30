// register file with bypass, 3R2W, parameterised with a type and a function in the module
module s3 #(parameter type D = logic [31:0], parameter int NR = 3, NW = 2, DEP = 16, bit Z0 = 1, localparam type A = logic [$clog2(DEP)-1:0]) (input logic clk_i, input logic rst_ni, input A [NR-1:0] raddr_i, output D [NR-1:0] rdata_o, input A [NW-1:0] waddr_i, input D [NW-1:0] wdata_i, input logic [NW-1:0] we_i);
 D [DEP-1:0] mem; logic [NW-1:0][DEP-1:0] dec;
 always_comb for (int unsigned j = 0; j < NW; j++) for (int unsigned i = 0; i < DEP; i++) dec[j][i] = (waddr_i[j] == i) ? we_i[j] : 1'b0;
 always_ff @(posedge clk_i or negedge rst_ni) if (~rst_ni) mem <= '{default: '0}; else begin for (int unsigned j = 0; j < NW; j++) for (int unsigned i = 0; i < DEP; i++) if (dec[j][i]) mem[i] <= wdata_i[j]; if (Z0) mem[0] <= '0; end
 for (genvar i = 0; i < NR; i++) always_comb begin rdata_o[i] = mem[raddr_i[i]]; for (int j = 0; j < NW; j++) if (we_i[j] && waddr_i[j] == raddr_i[i] && !(Z0 && raddr_i[i] == '0)) rdata_o[i] = wdata_i[j]; end
endmodule
