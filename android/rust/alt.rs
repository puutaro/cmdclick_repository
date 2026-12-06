#!/usr/bin/env rust-script

//! ```cargo
//! [dependencies]
//! nom = "7.1.3"
//! ```

use nom::branch::alt;
use nom::character::complete::{alpha1, digit1};
use nom::error::ErrorKind;
use nom::IResult;
use nom::{error_position, Err};

fn parser(input: &str) -> IResult<&str, &str> {
    alt((alpha1, digit1))(input)
}

fn main(){
    let alt_result = parser("abc123");
    println!("{alt_result:?}");
}