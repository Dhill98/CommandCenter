#include "RoverBackend.h"

#include <QNetworkReply>
#include <QNetworkRequest>
#include <QUrl>
#include <QPointer>


RoverBackend::RoverBackend(QObject *parent)
    : QObject(parent)
{
}

bool RoverBackend::isOnline() const
{
    return m_online;
}

void RoverBackend::setOnline(bool online)
{
    if (m_online == online) {
        return;
    }else {
        m_online = online;
        emit onlineChanged();
    }
}

void RoverBackend::connectTo(const QString &address){
    QUrl url; //so qt has built in api stuff so we pass in the reference of the ip address 
    url.setScheme("http"); //sets the network type the host name/ip address and the url /extention
    url.setHost(address);
    url.setPath("/status");
    QNetworkRequest request(url);
    request.setAttribute(QNetworkRequest::AutoDeleteReplyOnFinishAttribute, true);

    QPointer<QNetworkReply> reply{m_network.get(request)};

    QObject::connect(reply.data(), &QNetworkReply::finished, this, [this, reply] {
        handleConnectionReply(reply.data());

});
}

void RoverBackend::handleConnectionReply(QNetworkReply *reply){
    const bool requestSucceeded = reply->error() ==QNetworkReply::NoError;
    const bool roverIsReady = reply->readAll().contains("name=BigDave");
    const bool online = requestSucceeded && roverIsReady;

    setOnline(online);
    if(!online){
        emit connectionFailed();
    }
}




