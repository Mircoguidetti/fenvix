package pa; typedef enum logic [1:0] {IDLE, BUSY} st_t; localparam int W = 4; endpackage
package pb; typedef enum logic [1:0] {OFF, IDLE} pw_t; localparam int W = 6; endpackage
module z1(input clk, input [7:0] d, output logic [7:0] o, output e1); import pa::*; import pb::OFF; assign e1 = W != 4 || IDLE != 0 || OFF != 0; assign o = d; endmodule
