// pz6 localparam depends on array func
module t(input [7:0] a, output [15:0] g, h); typedef int arr_t [4]; function automatic arr_t mk(int s); for (int i = 0; i < 4; i++) mk[i] = s * i; endfunction localparam arr_t T = mk(3); assign g = T[a[1:0]]; assign h = a[1:0] * 4'd3; endmodule
