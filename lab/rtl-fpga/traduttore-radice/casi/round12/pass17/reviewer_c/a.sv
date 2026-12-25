//--- casesgn
module t(input signed [3:0] s, input [7:0] b, output logic [3:0] o);
 always_comb case (s) 8'h0f: o = 1; 8'hff: o = 2; default: o = 3; endcase
endmodule
//--- casesgn2
module t(input signed [3:0] s, input signed [7:0] a, input [7:0] u, output logic [3:0] o);
 always_comb case (s) a: o = 1; u: o = 2; default: o = 3; endcase
endmodule
//--- caseuns
module t(input [3:0] s, input signed [3:0] a, input signed [7:0] c, output logic [3:0] o);
 always_comb case (s) a: o = 1; c: o = 2; default: o = 3; endcase
endmodule
//--- casezs
module t(input signed [3:0] s, output logic [3:0] o);
 always_comb casez (s) 8'b0000_1???: o = 1; 8'b1111_1???: o = 2; default: o = 3; endcase
endmodule
//--- caseconst
module t(input signed [3:0] s, output logic [3:0] o);
 always_comb case (s) -1: o = 1; 8'h0e: o = 2; default: o = 3; endcase
endmodule
//--- caseins
module t(input signed [3:0] s, output logic [3:0] o);
 always_comb case (s) inside 8'h0f: o = 1; [8'h08:8'h0e]: o = 2; default: o = 3; endcase
endmodule
//--- wildeq
module t(input signed [3:0] s, output logic o, p);
 assign o = s ==? 8'b0000_1???; assign p = s ==? 8'hff;
endmodule
//--- caseeq
module t(input signed [3:0] s, output logic o, p);
 assign o = s === 8'h0f; assign p = s == 8'h0f;
endmodule
//--- tern
module t(input signed [3:0] s, input c, output logic [7:0] o, p);
 assign o = c ? s : 8'h01; assign p = c ? s : 8'sh01;
endmodule
//--- pinw
module sub(input [7:0] a, output signed [3:0] y); assign y = a[7:4]; endmodule
module t(input signed [3:0] s, output [7:0] o); sub u(.a(s), .y(o)); endmodule
//--- fnarg
module t(input signed [3:0] s, input [3:0] u, output logic [7:0] o, p);
 function automatic [7:0] f(input [7:0] a); return a; endfunction
 assign o = f(s); assign p = f(s + u);
endmodule
//--- retcase
module t(input signed [3:0] s, input [1:0] m, output logic [7:0] o);
 typedef enum logic signed [2:0] {A=-1,B=0,C=2} e; e x; assign x = e'(s[2:0]);
 always_comb unique case (x) A: o = 1; B: o = 2; 3'd2: o = 3; default: o = 4; endcase
endmodule
//--- shiftsgn
module t(input signed [7:0] s, input signed [3:0] n, output logic signed [15:0] o, p, q);
 assign o = s >>> n; assign p = s <<< n; assign q = (s >>> 1) + 8'h01;
endmodule
//--- powsgn
module t(input signed [3:0] s, input signed [2:0] n, output logic signed [15:0] o, p);
 assign o = s ** n; assign p = (-2) ** n;
endmodule
//--- arrcmp
module t(input [3:0] a, b, output logic o); logic [1:0] x [2], y [2];
 always_comb begin {x[0],x[1]} = a; {y[0],y[1]} = b; o = x == y; end
endmodule
//--- modneg
module t(input signed [7:0] s, d, output logic signed [15:0] o, p); assign o = s % d; assign p = s / d; endmodule
//--- unary
module t(input signed [3:0] s, output logic [7:0] o, p, q); assign o = -s; assign p = ~s; assign q = +s; endmodule
//--- enumnext
module t(input clk, input [2:0] a, output logic [2:0] o); typedef enum logic [2:0] {A=1,B=3,C=6} e; e x; always_ff @(posedge clk) x <= a[0] ? x.next : e'(a); assign o = x; endmodule
//--- ifx
module t(input [3:0] a, output logic o, p); assign o = a > 4'b1x00; assign p = (a & 4'bxx11) == 4'b0011; endmodule
//--- genloc
module t(input clk, input [3:0] d, output logic [3:0] o); parameter P = 4'hf; localparam Q = P + 1; assign o = Q > 15 ? d : ~d; endmodule
