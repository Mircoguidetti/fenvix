// top=t clocks=clk=2
package p; class cfg #(int W=8); typedef logic [W-1:0] t; static function automatic t rev(t x); for (int i=0;i<W;i++) rev[i]=x[W-1-i]; endfunction endclass
 let mx(a,b) = ((a)>(b)?(a):(b)); typedef enum logic [3:0] {R0=1,R1=2,R2=4,R3=8} oh; function automatic int popc(input logic [31:0] v); int c=0; while (v) begin c++; v&=v-1; end return c; endfunction endpackage
module t import p::*; (input clk, input [7:0] a,b, input [3:0] s, output logic [7:0] r, m, output logic [2:0] f, output logic h, output var oh st, output [7:0] o, output logic [15:0] sx);
 assign r=cfg#(8)::rev(a); assign m=mx(a,b); assign h = a inside {[8'd3:8'd9], 8'h1?, b}; assign f={$onehot(s),$onehot0(s),$isunknown(s)};
 always_ff @(posedge clk) unique case (st) R0: st<=R1; R1: st<= s[0]?R2:R0; R2: st<=R3; R3: st<=st.first(); default: st<=st.last(); endcase
 wire [7:0] lo; alias lo = o; assign lo=a&b; always_comb begin sx=16'(signed'(a[3:0])); sx[$high(sx)-:$bits(b)]^=b; end
endmodule
