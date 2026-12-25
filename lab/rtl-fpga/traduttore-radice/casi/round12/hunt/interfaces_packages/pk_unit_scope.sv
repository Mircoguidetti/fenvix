localparam [3:0] UK = 4'd11; function automatic [3:0] uf(input [3:0] a); return a ^ UK; endfunction
module pk_unit_scope(input clk, input [3:0] a, output logic [3:0] o); always_ff @(posedge clk) o <= uf(a) + $unit::UK; endmodule
