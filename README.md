# Information
Information is a library that allows Swift to easily access Info.plist files.

## Features and Futures
I would like the framework to have the following features
- [x] InformationStringKey makes it easy to identify keys
- [x] Use the Information macro to easily retrieve values
- [ ] Validate that the key is valid before execution
Those not checked are to be realized in the future. However, we do not know when this will be, as our vision for implementation is not set in stone.
## Usage
### Basic Framework Usage
Basically, all you have to do is specify a predefined Key in the Information macro. By attaching this to a variable, you get the value you want to get.
#### Model Definition
```swift
import Information

@Information(key: .copyright) var copyright
```
* Key can be given as a string as is, or you can pass any Key you like.

## Installation
You can add it to your project using the Swift Package Manager To add Information to your Xcode project, select File > Add Package Dependancies... and find the repository URL:  
`https://github.com/KC-2001MS/Information.git`.

## Contributions
See [CONTRIBUTING.md](https://github.com/KC-2001MS/Information/blob/main/CONTRIBUTING.md) if you want to make a contribution.

## Documents
Documentation on the Information framework can be found [here](https://iroiro.dev/Information/documentation/information/).

## License
This library is released under Apache-2.0 license. See [LICENSE](https://github.com/KC-2001MS/Information/blob/main/LICENSE) for details.

## Supporting
If you would like to make a donation to this project, please click here. The money you give will be used to improve my programming skills and maintain the application.  
<a href="https://www.buymeacoffee.com/iroiro" target="_blank">
    <img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" style="height: 60px !important;width: 217px !important;" >
</a>  
[Pay by PayPal](https://paypal.me/iroiroWork?country.x=JP&locale.x=ja_JP)

## Author
[Keisuke Chinone](https://github.com/KC-2001MS)
