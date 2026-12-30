module a1(input logic [31:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 localparam logic [7:0] P = lane(32'h12345678, 4);
 assign y = lane(a, 1); assign z = P + 8'd1;
endmodule
module a2(input logic [31:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k +: 8]; endfunction
 localparam logic [7:0] P = lane(32'h12345678, 28);
 always_comb for (int i = 0; i < 3; i++) y[i*2 +: 2] = lane(a, i); assign z = P;
endmodule
module a3(input logic [31:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input logic [5:0] k); return x[k +: 8]; endfunction
 localparam logic [7:0] P = lane(32'h12345678, 28);
 assign y = lane(a, 3); assign z = P;
endmodule
module a4(input logic [31:0] a, output logic [7:0] y, output logic z);
 function automatic logic b(input logic [4:0] x, input int k); return x[k]; endfunction
 localparam bit P = b(5'h1f, 9);
 assign y = {8{b(a[4:0], 3)}}; assign z = P;
endmodule
module a5(input logic [31:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 localparam logic [7:0] P = lane(32'h12345678, 4);
 assign y = a[7:0]; assign z = P + 8'd1;
endmodule
