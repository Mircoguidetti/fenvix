module t #(parameter type T = logic [5:0], parameter int R = 2)(input logic clk, input T a, b, output T y, output int k, output logic [7:0] w);
 let mx(p, q) = p > q ? p : q; let av(p,q) = (p + q) >> 1; localparam int RI = int'(7.5); localparam type U = struct packed { T hi; logic [1:0] lo; };
 U u; always_ff @(posedge clk) begin y <= mx(a,b); k <= RI + av(a,b); u <= '{hi: a ^ b, lo: 2'b10}; end assign w = u;
endmodule
