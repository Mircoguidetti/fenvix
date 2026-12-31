typedef logic [7:0] b_t; typedef b_t vec_t [4]; typedef struct packed {b_t [1:0] d; logic [1:0] k; logic l;} ch_t;
package q; function automatic logic [7:0] rev(input logic [7:0] x); rev = {<<{x}}; endfunction function automatic logic [31:0] bsw(input logic [31:0] x); return {<<8{x}}; endfunction endpackage
module sub #(int N = 4)(input logic clk, input vec_t a, input ch_t c [2], output vec_t y, output ch_t o [2]); always_ff @(posedge clk) begin y <= '{a[3], a[2], q::rev(a[1]), a[0] + 8'd1}; o <= '{default: '{d: '{a[0], a[1]}, k: 2'b10, l: c[0].l}}; if (c[1].k[0]) o[1] <= c[1]; end endmodule
module t(input logic clk, input logic [31:0] a, input logic [37:0] c, output logic [31:0] y, z, output logic [37:0] o, output logic [7:0] s); vec_t va, vy; ch_t vc [2], vo [2]; 
 always_comb begin foreach (va[i]) va[i] = a[8*i +: $bits(b_t)]; {vc[1], vc[0]} = c; foreach (vy[i]) y[8*i +: 8] = vy[i]; o = {vo[1], vo[0]}; z = q::bsw(a) ^ {4{q::rev(y[7:0])}}; end
 sub u(.clk, .a(va), .c(vc), .y(vy), .o(vo)); logic signed [7:0] t1; assign t1 = signed'(a[7:0]) >>> 2; assign s = unsigned'(t1) + 8'($unsigned(t1) >> 3);
endmodule
