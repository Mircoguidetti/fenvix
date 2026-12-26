module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [3:0] x,z;} s_t; s_t s,t2; always_comb begin s=a; if(b[0]) s.x=1; if(b[0]) s.z=2; if (b[0]) t2=s; else t2=b; if (b[1]) t2.x=s.z; if (b[1]) s.z=t2.x+1; y={s,t2}; end logic [3:0] sx,sz,tx,tz,sz2; assign sx=b[0]?1:a[7:4]; assign sz=b[0]?2:a[3:0]; assign tz=b[0]?sz:b[3:0]; assign tx=b[1]?sz:b[0]?sx:b[7:4]; assign sz2=b[1]?sz+1:sz; assign r={sx,sz2,tx,tz};

endmodule
