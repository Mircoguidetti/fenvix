//T d_func_arr
module d_func_arr(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
typedef logic [7:0] v_t[4]; function automatic logic [7:0] sum(input v_t x); sum=0; foreach(x[k]) sum+=x[k]; endfunction v_t q; always_comb begin q='{a,b,a^b,8'd3}; y=sum(q); z=0; end
endmodule
