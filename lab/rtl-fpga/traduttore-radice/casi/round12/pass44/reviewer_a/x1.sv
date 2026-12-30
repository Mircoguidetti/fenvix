module x1(input clk, input [1:0] op, input [7:0] a, b, output logic [7:0] y, z, output logic [15:0] w, output logic [7:0] u, v);
 localparam logic [7:0] K = 8'h5a; wire [7:0] k0 = K; wire en1 = 1'b1; wire [3:0] lim = 4'd3;
 always_comb case (op) 0: y = a + k0; 1: y = b; 2: y = a & k0; default: y = 'x; endcase
 always_comb begin z = 'x; if (op[0]) z = a ^ k0; else if (op[1]) z = {a[3:0], lim}; end
 assign w = op==3 ? 16'bx : {a, k0} + 16'd1;
 always_ff @(posedge clk) begin u <= en1 ? (op==0 ? a : op==1 ? k0 : 8'hxx) : b; if (en1) v <= op[0] ? {4'bx, lim} : a; end
endmodule
