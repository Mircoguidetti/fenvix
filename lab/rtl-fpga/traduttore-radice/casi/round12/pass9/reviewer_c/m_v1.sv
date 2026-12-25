module v1(input clk, rst_n, input [7:0] a, b, input [2:0] s, output logic [7:0] y, output logic [7:0] z, output logic [15:0] w);
 // static function var + instance arrays + hierarchical task
 function static logic [7:0] cntf(input logic e); logic [7:0] c = 8'd5; if (e) c = c + 1; return c; endfunction
 always_ff @(posedge clk) y <= cntf(a[0]);
 logic [7:0] tab [0:7] = '{1,2,3,4,5,6,7,8}; always_ff @(posedge clk) if (b[7]) tab[s] <= a; assign z = tab[s ^ 3'd1] + tab[3'(s+1)];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) w <= '0; else w <= w + {tab[0], tab[7]};
endmodule
