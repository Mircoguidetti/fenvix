module c_zd_full_3(input clk, c, input [0:0] s, input [0:0] a, b, output logic [0:0] y, v); logic [0:0] q, z; task tt; z = 0;
    case (s)
      1'd0, 3'd1: q = 1'(s);
    endcase
    if (q > b) z = q; else z = ~q;
 endtask always @* tt; assign y = q, v = z; endmodule
