/*
 * Copyright (c) 2026 Jonathan Baxter
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module NOT(input a, output y); assign y = ~a; endmodule
module OR(input a, b, output y); assign y = a | b; endmodule
module NOR(input a, b, output y); assign y = ~(a | b); endmodule
module AND(input a, b, output y); assign y = a & b; endmodule
module NAND(input a, b, output y); assign y = ~(a & b); endmodule
module XOR(input a, b, output y); assign y = a ^ b; endmodule
module XNOR(input a, b, output y); assign y = ~(a ^ b); endmodule

module half_adder(input a, b, output y, c);
	XOR x1(a, b, y);
	AND a1(a, b, c);
endmodule

module full_adder(input a, b, cin, output y, c);
	wire sum1, carry1, carry2;
	half_adder ha1(a, b, sum1, carry1);
	half_adder ha2(sum1, cin, y, carry2);
	OR o1(carry1, carry2, c);
endmodule

module adder8(input [7:0] a, b, input cin, output [7:0] y, output c);
	wire [6:0] carry;
	full_adder fa1(a[0], b[0], cin, y[0], carry[0]);
	full_adder fa2(a[1], b[1], carry[0], y[1], carry[1]);
	full_adder fa3(a[2], b[2], carry[1], y[2], carry[2]);
	full_adder fa4(a[3], b[3], carry[2], y[3], carry[3]);
	full_adder fa5(a[4], b[4], carry[3], y[4], carry[4]);
	full_adder fa6(a[5], b[5], carry[4], y[5], carry[5]);
	full_adder fa7(a[6], b[6], carry[5], y[6], carry[6]);
	full_adder fa8(a[7], b[7], carry[5], y[7], c);
endmodule

module inverse8(input [7:0] a, input inverse, output [7:0] y);
	XOR xor1(a[0], inverse, y[0]);
	XOR xor2(a[1], inverse, y[1]);
	XOR xor3(a[2], inverse, y[2]);
	XOR xor4(a[3], inverse, y[3]);
	XOR xor5(a[4], inverse, y[4]);
	XOR xor6(a[5], inverse, y[5]);
	XOR xor7(a[6], inverse, y[6]);
	XOR xor8(a[7], inverse, y[7]);
endmodule

// Mode: 0 = Add, 1 = Sub
module alu(input [7:0] a, b, input mode, output [7:0] y, output c);
	wire [7:0] newB;
	inverse8 inv1(b, mode, newB);
	adder8 add1(a, newB, mode, y, c);
endmodule

module tt_um_example (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  // All output pins must be assigned. If not used, assign to 0.
    alu alu1(ui_in, ui_in, ui_in[0], uo_out, );
  assign uio_out = 0;
  assign uio_oe  = 0;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, clk, rst_n, 1'b0};

endmodule
