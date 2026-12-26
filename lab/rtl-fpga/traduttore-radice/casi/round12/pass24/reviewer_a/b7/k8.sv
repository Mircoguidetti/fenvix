module k8(input clk, input rst_n, input [7:0] d, output logic [7:0] q, output logic par); logic [7:0] st [2][2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) st <= '{default: '0}; else begin st[0][0] <= d; st[0][1] <= st[0][0]; st[1] <= st[0]; end
assign q = st[1][1]; function logic pf(input logic [7:0] x); pf = 0; foreach (x[i]) pf ^= x[i]; endfunction assign par = pf(st[1][0]);
endmodule
