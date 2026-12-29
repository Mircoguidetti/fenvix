// parametrized leading zero tree, recursive module, functions in package class-like
module lzc #(parameter int W=16, localparam int L=$clog2(W))(input logic [W-1:0] x, output logic [L-1:0] n, output logic z);
 if (W==2) begin : b assign n=~x[1]; assign z=~|x; end else begin : r logic [L-2:0] h,l; logic hz,lz; lzc #(W/2) uh(.x(x[W-1:W/2]),.n(h),.z(hz)); lzc #(W/2) ul(.x(x[W/2-1:0]),.n(l),.z(lz)); assign n = hz ? {1'b1,l} : {1'b0,h}; assign z = hz&lz; end endmodule
module b3(input logic clk, input logic [63:0] a, input logic [5:0] sa, output logic [63:0] norm, output logic [5:0] n, output logic z, output logic [127:0] rot, output logic [63:0] rev, output logic par);
 logic [5:0] k; logic kz; lzc #(64) u(.x(a),.n(k),.z(kz)); logic [127:0] dd; assign dd={a,a};
 always_ff @(posedge clk) begin norm<=a<<k; n<=k; z<=kz; rot<= (dd>>sa) | (dd<<(128-sa)); rev<={<<8{a}}; par<=^a; end endmodule
