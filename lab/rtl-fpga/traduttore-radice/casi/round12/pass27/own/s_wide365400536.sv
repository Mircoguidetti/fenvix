//C clk=2
module case_365400536(input clk, input [94:0] a, input [63:0] b, input signed [31:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic signed [119:0] v0; 
always_comb case (a) 0: v0 = 4'((b[c -: 1] & 2'h0)); 1: v0 = ((64'shffffffffffffffff / 64'shffffffffffffffff) % 32'sh20); 2: v0 = (8'(c[8:0]) << 65); 3: v0 = {(b ? 31'h1f : 65'sh841e37a7b7c6a8f5), 65'(a)}; 4: v0 = ({b, c} >>> 1); default: v0 = ({1{a}} ? -((b + b)) : (c < (b ~^ a))); endcase
assign o0 = (^(({c, 16'shffff} - !(a[c +: 33]))) >> c[1:0]);
always_ff @(posedge clk) o1 <= {{1{4'((a >>> c))}}, ((c < (64'h1 << b)) << c[1:0])};
assign o2 = 90'($unsigned(33'h1ffffffff));
assign o3 = ({90'($unsigned(c[b[1:0]])), (c[c -: 2] >>> c)} + 16'shffff);
endmodule
