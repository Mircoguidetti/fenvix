primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_un1(input [3:0] a, input [1:0] s, output logic [3:0] y); typedef struct packed {logic [1:0] h; logic [1:0] l;} st; st m; always_comb begin m = '{l: s, default: '1}; y = m ^ a; end endmodule //S a=0,s=1 //O y //W d
